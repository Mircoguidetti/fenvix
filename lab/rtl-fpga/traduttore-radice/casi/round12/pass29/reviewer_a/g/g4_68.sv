// s #(.R($signed($signed({5'(g), 2'd1})))) u(a, o[g*4 +: 4]);
module g4_68(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'hd; localparam W = 7; localparam [7:0] Q = 8'hcd;
 for (genvar g = 7; g >= 0; g--) begin : G
  localparam logic [2:0] K = $signed(8'sd38);
  s #(.R($signed($signed({5'(g), 2'd1})))) u(a, o[g*4 +: 4]);
 end
endmodule
module s #(parameter int R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
