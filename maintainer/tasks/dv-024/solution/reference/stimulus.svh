
apply('0,1);
drive[5]=0;apply(drive,3);drive[5]=1;apply(drive,2);
for(integer digit=0;digit<16;digit=digit+1) begin
  drive[4]=1;drive[3:0]=digit;apply(drive,$urandom_range(2,5));
  drive[4]=0;apply(drive,$urandom_range(2,5));
end
drive[4]=0;apply(drive,4100000);
if($test$plusargs("qualification_history")) begin
  string scenario;
  if(!$value$plusargs("witness=%s",scenario)) $fatal(1,"witness selector required");
  drive[5]=0;apply(drive,3);drive[5]=1;apply(drive,2);
  if(scenario=="password" || scenario=="change") begin
    drive[4]=1;drive[3:0]=1;slow_tick(drive);slow_tick(drive);
    drive[3:0]=2;slow_tick(drive);slow_tick(drive);
    drive[4]=0;slow_tick(drive);
    if(scenario=="change") begin
      drive[4]=1;drive[3:0]=10;slow_tick(drive);
      drive[3:0]=1;slow_tick(drive);slow_tick(drive);
      drive[3:0]=2;slow_tick(drive);slow_tick(drive);
      drive[4]=0;slow_tick(drive);
      drive[4]=1;drive[3:0]=3;slow_tick(drive);
      drive[3:0]=4;slow_tick(drive);
      drive[3:0]=7;slow_tick(drive);
      drive[3:0]=8;slow_tick(drive);
      drive[3:0]=3;slow_tick(drive);
      drive[3:0]=4;slow_tick(drive);
      drive[3:0]=7;slow_tick(drive);
      drive[3:0]=8;slow_tick(drive);
      drive[4]=0;slow_tick(drive);
    end
  end else if(scenario=="wrong" || scenario=="blocked_entry") begin
    repeat(scenario=="wrong" ? 1 : 3) begin
      drive[4]=1;drive[3:0]=0;repeat(4)slow_tick(drive);
      drive[4]=0;repeat(5)slow_tick(drive);
    end
    drive[4]=1;drive[3:0]=1;repeat(2)slow_tick(drive);
  end else $fatal(1,"unknown witness selector");
  drive[4]=0;apply(drive,200010);
end
begin : mandatory_native_history
  drive[4]=1;drive[3:0]=1;slow_tick(drive);slow_tick(drive);
  drive[3:0]=2;slow_tick(drive);slow_tick(drive);
  drive[4]=0;repeat(12)slow_tick(drive);
  drive[4]=1;drive[3:0]=1;slow_tick(drive);slow_tick(drive);
  drive[3:0]=2;slow_tick(drive);slow_tick(drive);
  drive[4]=0;slow_tick(drive);
  drive[4]=1;drive[3:0]=10;slow_tick(drive);
  drive[3:0]=1;slow_tick(drive);slow_tick(drive);
  drive[3:0]=2;slow_tick(drive);slow_tick(drive);
  drive[4]=0;slow_tick(drive);
  drive[4]=1;drive[3:0]=3;slow_tick(drive);
  drive[3:0]=4;slow_tick(drive);
  drive[3:0]=7;slow_tick(drive);
  drive[3:0]=8;slow_tick(drive);
  drive[3:0]=3;slow_tick(drive);
  drive[3:0]=4;slow_tick(drive);
  drive[3:0]=7;slow_tick(drive);
  drive[3:0]=8;slow_tick(drive);
  drive[4]=0;slow_tick(drive);
  drive[5]=0;apply(drive,3);drive[5]=1;apply(drive,2);
  repeat(3)begin
    drive[4]=1;drive[3:0]=0;repeat(4)slow_tick(drive);
    drive[4]=0;repeat(5)slow_tick(drive);
  end
  drive[4]=1;drive[3:0]=1;repeat(102)slow_tick(drive);
  drive[5]=0;apply(drive,3);drive[5]=1;apply(drive,2);
  // Exercise timeout at each incomplete normal password position.
  for(integer partial=1;partial<=3;partial++) begin
    drive[4]=1;drive[3:0]=1;repeat(partial)slow_tick(drive);
    drive[4]=0;repeat(6)slow_tick(drive);
  end
end
drive[5]=0;apply(drive,3);drive[5]=1;apply(drive,2);

// Legal public-pin histories. Native clock/dividers and independent predictor remain unchanged.
begin : additional_native_paths
  // One wrong digit at a time isolates each password equality without reaching blocked mode.
  for(integer wrong=0;wrong<4;wrong++) begin
    drive=0;apply(drive,3);drive[5]=1;apply(drive,2);
    for(integer pos=0;pos<4;pos++) begin
      drive[4]=1;drive[3:0]=(pos==wrong)?9:((pos<2)?1:2);slow_tick(drive);
    end
  end
  // Reject a non-decimal key and an absent key in every normal input position.
  drive=0;apply(drive,3);drive[5]=1;apply(drive,2);
  for(integer pos=0;pos<4;pos++) begin
    drive[4]=1;drive[3:0]=15;slow_tick(drive);
    drive[4]=0;drive[3:0]=1;slow_tick(drive);
    drive[4]=1;drive[3:0]=(pos<2)?1:2;slow_tick(drive);
  end
  // A valid non-command while unlocked must preserve the native timeout behavior.
  drive[4]=1;drive[3:0]=9;slow_tick(drive);
  // Reject each independent old-password digit in the change-password flow.
  for(integer wrong=0;wrong<4;wrong++) begin
    drive=0;apply(drive,3);drive[5]=1;apply(drive,2);
    drive[4]=1;drive[3:0]=1;slow_tick(drive);slow_tick(drive);
    drive[3:0]=2;slow_tick(drive);slow_tick(drive);
    drive[3:0]=10;slow_tick(drive);
    for(integer pos=0;pos<4;pos++) begin
      drive[3:0]=(pos==wrong)?9:((pos<2)?1:2);slow_tick(drive);
    end
    drive[4]=0;slow_tick(drive);
  end
  // Timeout before each of the four old-password entries and each new-password entry.
  for(integer phase=0;phase<2;phase++) begin
    for(integer partial=0;partial<4;partial++) begin
      drive=0;apply(drive,3);drive[5]=1;apply(drive,2);
      drive[4]=1;drive[3:0]=1;slow_tick(drive);slow_tick(drive);
      drive[3:0]=2;slow_tick(drive);slow_tick(drive);
      drive[3:0]=10;slow_tick(drive);
      if(phase==1) begin
        drive[3:0]=1;slow_tick(drive);slow_tick(drive);
        drive[3:0]=2;slow_tick(drive);slow_tick(drive);
        drive[4]=0;slow_tick(drive);drive[4]=1;
      end
      for(integer pos=0;pos<partial;pos++) begin
        drive[3:0]=(pos<2)?1:2;slow_tick(drive);
      end
      // Both absent-key and non-decimal-key rejection at the selected position.
      drive[4]=1;drive[3:0]=15;slow_tick(drive);
      drive[4]=0;drive[3:0]=1;repeat(4)slow_tick(drive);
    end
  end
end
drive=0;apply(drive,3);drive[5]=1;apply(drive,2);
