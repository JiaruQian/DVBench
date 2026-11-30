package meta_package;
typedef struct {
logic [7:0] traffic_class;
logic [7:0] hdr_len;
logic [11:0] buf_ptr;
logic [13:0] len;
logic [2:0] port;
logic [11:0] rci;
logic [11:0] fid;
logic [9:0] tid;
logic type1;
logic type3;
logic discard;
} irl_lh_meta_type;
typedef struct {
logic [7:0] traffic_class;
logic [7:0] hdr_len;
logic [11:0] buf_ptr;
logic [13:0] len;
logic [2:0] port;
logic [11:0] rci;
logic [11:0] fid;
logic [9:0] tid;
logic type1;
logic type3;
logic discard;
} lh_ecdsa_meta_type;
typedef struct {
logic [7:0] hdr_len;
logic [11:0] buf_ptr;
logic [13:0] len;
logic [2:0] port;
logic [11:0] rci;
logic [11:0] fid;
logic [9:0] tid;
logic type1;
logic type3;
logic discard;
} lh_pp_meta_type;
endpackage
