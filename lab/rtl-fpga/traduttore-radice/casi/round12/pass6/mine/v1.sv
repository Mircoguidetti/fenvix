//C clk=2@0
module v1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [2:0] p);
  reg [5:0] q3_m, q3;
always_latch if (~clk) q3_m = (d + 1);
always_latch if (clk) q3 = q3_m;
  wire [3:1] q4_k;
assign q4_k[1] = (d < q3);
assign q4_k[3] = q4_k[2] | (sel | sel);
assign q4_k[2] = q4_k[1] ^ (en ^ en);
  reg q4_s = 0;
always @(posedge clk) q4_s = q4_k[3];
  reg [5:0] q4 = 0;
always @(posedge q4_s) q4 <= (en ? q3 : e);
assign p = {en, sel, q4_s};
endmodule
