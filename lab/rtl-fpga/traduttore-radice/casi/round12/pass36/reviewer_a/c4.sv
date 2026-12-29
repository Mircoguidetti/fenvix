// bfloat16 -> int8 quantize, softmax-ish LUT by function, ROM by initial for loop, sticky shift
module c4(input logic clk, input logic [15:0] bf, input logic [7:0] zp, input logic [3:0] a, output logic signed [7:0] q, output logic [15:0] lut, output logic ov);
 logic [15:0] rom [16]; initial for (int i=0;i<16;i++) rom[i] = 16'((i*i*257) ^ (i<<11)); 
 logic s; logic [7:0] e; logic [7:0] m; logic [23:0] sh; logic [15:0] mag; logic g, st; logic signed [16:0] r; logic signed [17:0] z;
 always_comb begin {s,e}=bf[15:7]; m={|e,bf[6:0]}; sh = e >= 134 ? {16'b0,m} << (e-134) : e < 118 ? 0 : ({m,16'b0} >> (134-e)); 
  if (e>=134) begin mag = e > 142 ? 16'hffff : sh[15:0]; g=0; st=0; end else begin mag = {8'b0,sh[23:16]}; g = sh[15]; st = |sh[14:0]; end 
  if (g & (st | mag[0])) mag++; r = s ? -$signed({1'b0,mag}) : $signed({1'b0,mag}); z = r + $signed({1'b0,zp}) - 128; end
 always_ff @(posedge clk) begin ov <= z > 127 || z < -128; q <= z > 127 ? 8'sd127 : z < -128 ? -8'sd128 : 8'(z); lut <= rom[a] + rom[~a]; end endmodule
