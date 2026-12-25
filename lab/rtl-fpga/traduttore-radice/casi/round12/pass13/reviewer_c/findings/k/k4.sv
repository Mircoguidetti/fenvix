module k4s(input [3:0] i, output [3:0] o, output [3:0] n); assign o = 4'd9; assign n = i; endmodule
module k4(input clk, input [3:0] a, output logic [3:0] q);
  wire [15:0] w; k4s u(.i(4'd1), .o(w[3:0]), .n(w[7:4])); k4s v(.i(a), .o(w[11:8]), .n(w[15:12]));
  always_ff @(posedge clk) q <= w[3:0] ^ w[7:4] ^ w[11:8] ^ w[15:12];
endmodule
