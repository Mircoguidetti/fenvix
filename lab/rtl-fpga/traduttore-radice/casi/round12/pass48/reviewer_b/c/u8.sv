// softmax-ish: lut interp, max finder, log2, exponent, signed Q formats, real param conversions avoided
module t #(parameter int F=4)(input logic clk, rst, input logic signed [3:0][9:0] x, output logic [3:0][7:0] y, output logic signed [9:0] mx, output logic [4:0] lg);
  localparam logic [7:0] EXP[0:16] = '{255,240,225,211,199,187,175,165,155,145,136,128,120,113,106,100,94}; logic signed [3:0][10:0] df; logic [3:0][9:0] ex; logic [11:0] s;
  function automatic logic signed [9:0] max2(logic signed [9:0] a, logic signed [9:0] b); return (a>b)?a:b; endfunction
  always_comb mx = max2(max2(x[0],x[1]),max2(x[2],x[3]));
  always_ff @(posedge clk) for (int i=0;i<4;i++) df[i] <= mx - signed'(x[i]);
  always_comb begin s = '0; for (int i=0;i<4;i++) begin automatic logic [3:0] ip = df[i][7:4]; automatic logic [3:0] fr = df[i][3:0]; automatic logic [11:0] m = (EXP[ip]*(5'd16-fr) + EXP[ip+5'd1]*fr) >> 4; ex[i] = |df[i][10:8] ? '0 : 10'(m) >> (df[i][7:6]); s += 12'(ex[i]); end lg = '0; for (int b=0;b<12;b++) if (s[b]) lg = 5'(b); end
  always_ff @(posedge clk) if (rst) y <= '0; else foreach (y[i]) y[i] <= 8'(({ex[i],8'b0} >> lg));
endmodule
