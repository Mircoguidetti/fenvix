// fp16 adder by hand with lzc by loop with return
module a03(input logic clk, input logic [15:0] x, y, input logic sub, output logic [15:0] z, output logic [4:0] flags);
  function automatic logic [3:0] lzc(input logic [13:0] v); for (int i=13;i>=0;i--) if (v[i]) return 4'(13-i); return 4'd14; endfunction
  logic sa, sb, sw; logic [4:0] ea, eb; logic [10:0] ma, mb; logic [13:0] A, B; logic [4:0] d; logic st;
  logic [14:0] s; logic [3:0] l; logic signed [6:0] e; logic [13:0] n; logic ru; logic [15:0] zz;
  always_comb begin
    sw = x[14:0] < y[14:0];
    {sa,ea,ma} = sw ? {y[15]^sub, y[14:10], |y[14:10], y[9:0]} : {x[15], x[14:10], |x[14:10], x[9:0]};
    {sb,eb,mb} = sw ? {x[15], x[14:10], |x[14:10], x[9:0]} : {y[15]^sub, y[14:10], |y[14:10], y[9:0]};
    d = ea - eb; A = {ma,3'b0}; {B,st} = 15'({mb,3'b0,1'b0} >> d); 
    st = |(({mb,3'b0} << (14 - ((d>14)?14:d))) & 14'h3fff) && d!=0;
    B[0] = B[0] | st;
    s = (sa==sb) ? A + B : A - B; e = $signed({2'b0,ea}); l = 0; n = '0;
    if (s[14]) begin n = s[14:1]; n[0] = n[0] | s[0]; e++; end
    else begin l = lzc(s[13:0]); if (l >= ea) begin n = s[13:0] << (ea==0?0:ea-1); e = 0; end else begin n = s[13:0] << l; e -= 7'(l); end end
    ru = n[2] & (n[1] | n[0] | n[3]);
    zz = {sa, e[4:0], n[12:3]} + 16'(ru);
    if (e >= 31 || (&zz[14:10])) zz = {sa, 5'h1f, 10'd0};
    if (s == 0) zz = '0;
    if (&ea) zz = {sa, 5'h1f, (|ma[9:0]) | ((&eb) & (sa^sb)), 9'd0};
  end
  always_ff @(posedge clk) begin z <= zz; flags <= {ru, st, sw, e[6], s==0}; end
endmodule
