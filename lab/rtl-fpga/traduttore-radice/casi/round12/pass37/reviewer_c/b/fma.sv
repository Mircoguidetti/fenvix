module fma32 (input logic clk, input logic [2:0] rm, input logic [31:0] a,b,c, output logic [31:0] y, output logic [4:0] fl);
  logic sa,sb,sc; logic [7:0] ea,eb,ec; logic [23:0] ma,mb,mc; logic [47:0] mp; logic signed [9:0] ep, d; logic [75:0] ac; logic stk; logic [76:0] sum; logic neg; logic [6:0] lz; logic [76:0] nm; logic signed [9:0] en;
  assign {sa,ea}=a[31:23]; assign {sb,eb}=b[31:23]; assign {sc,ec}=c[31:23]; assign ma={|ea,a[22:0]}; assign mb={|eb,b[22:0]}; assign mc={|ec,c[22:0]};
  function automatic logic [6:0] clz(input logic [76:0] v); clz = 7'd77; for (int i=76;i>=0;i--) if (v[i]) return 7'(76-i); endfunction
  always_comb begin : align
    logic [99:0] t;
    mp = ma*mb; ep = $signed({2'b0,ea})+$signed({2'b0,eb})-10'sd127; d = ep - $signed({2'b0,ec}) + 10'sd27;
    t = {mc,76'b0}; stk = 0;
    if (d < 0) begin ac = t[99:24]; stk = |mp; end else if (d > 99) begin ac='0; stk=|mc; end else begin ac = 76'({t >> d} >> 24); stk = |(t & ((100'd1 << (d[6:0]+24)) - 1)); end
  end
  logic sp; assign sp = sa^sb;
  always_comb begin
    logic [76:0] A, B; A = {1'b0, ac}; B = d<0 ? '0 : {28'b0, mp, 1'b0};
    neg = 0; if (sp==sc) sum = A+B; else begin sum = A-B; if (sum[76]) begin neg=1; sum = -sum; end end
    lz = clz(sum); nm = sum << lz; en = ep + 10'sd30 - $signed({3'b0,lz});
  end
  logic [23:0] q; logic g, s, up; logic [24:0] r;
  always_comb begin q = nm[76-:24]; g = nm[52]; s = |nm[51:0] | stk;
    case (rm) 3'd0: up = g & (s|q[0]); 3'd1: up=0; 3'd2: up = (sc^neg) & (g|s); 3'd3: up = ~(sc^neg) & (g|s); 3'd4: up=g; default: up='x; endcase
    r = {1'b0,q}+25'(up); end
  always_ff @(posedge clk) begin fl <= {1'b0,1'b0,en>=255,en<=0,g|s}; if (en >= 255) y <= {sc^neg,8'hff,23'b0}; else if (en<=0) y<={sc^neg,31'b0}; else y <= {sc^neg, 8'(en)+8'(r[24]), r[24]?r[23:1]:r[22:0]}; end
endmodule
