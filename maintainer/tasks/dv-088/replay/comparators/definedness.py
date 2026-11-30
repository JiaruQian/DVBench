"""D comparison for the recovered dv088 histories, including retained payload.

The three output payload registers are not reset. The bound native histories
have all-X payload before their first valid capture and fully defined payload
at that capture. This adapter deliberately rejects other initialization trace
shapes pending review; it does not silently infer a general X-don't-care rule.
"""
PAYLOAD_VALID = {
    'bdma2csb_resp_pd': 'bdma2csb_resp_valid',
    'bdma2mcif_rd_req_pd': 'bdma2mcif_rd_req_valid',
    'bdma2mcif_wr_req_pd': 'bdma2mcif_wr_req_valid',
}


class Definedness:
    def __init__(self, ports):
        self.offsets = {}
        self.width = 0
        for port in ports:
            self.offsets[port['name']] = (self.width, self.width + port['width'])
            self.width += port['width']
        assert self.width == 636
        self.initialized = dict.fromkeys(PAYLOAD_VALID, False)
        self.first_capture = dict.fromkeys(PAYLOAD_VALID, None)
        self.masked_bits = 0
        self.points = 0
        self.previous_time = -1

    def compare(self, stamp, actual, candidate, trusted):
        actual = actual.lower()
        trusted = trusted.lower()
        if stamp <= self.previous_time:
            raise ValueError('Golden sample times must increase strictly')
        self.previous_time = stamp
        if len(actual) != self.width or len(trusted) != self.width or actual != trusted:
            raise ValueError('Golden/reference output disagreement or malformed trusted vector')
        if set(actual) - set('01xz'):
            raise ValueError('Non-four-state Golden sample')
        excluded = []
        for name, valid in PAYLOAD_VALID.items():
            lo, hi = self.offsets[name]
            vlo, vhi = self.offsets[valid]
            flag, payload = actual[vlo:vhi], actual[lo:hi]
            if not self.initialized[name]:
                if flag == '1' and set(payload) <= set('01'):
                    self.initialized[name] = True
                    self.first_capture[name] = stamp
                elif flag == '0' and set(payload) == {'x'}:
                    excluded.append((lo, hi))
                else:
                    raise ValueError('Unqualified initial payload capture history: ' + name)
        masked = sum(hi - lo for lo, hi in excluded)
        self.masked_bits += masked
        self.points += 1
        compared = self.width - masked
        if candidate is None or len(candidate) != self.width or set(candidate.lower()) - set('01xz'):
            return {'different': True, 'compared_bits': compared, 'masked_bits': masked}
        candidate = candidate.lower()
        position = 0
        differs = False
        for lo, hi in sorted(excluded):
            differs |= actual[position:lo] != candidate[position:lo]
            position = hi
        differs |= actual[position:] != candidate[position:]
        return {'different': differs, 'compared_bits': compared, 'masked_bits': masked}

    def summary(self):
        return {'points': self.points, 'masked_uninitialized_bits': self.masked_bits,
                'compared_bits': self.points * self.width - self.masked_bits,
                'first_capture_ps': self.first_capture,
                'all_payloads_captured': all(self.initialized.values())}
