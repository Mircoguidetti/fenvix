module g1(input logic [7:0] a, output logic [7:0] y); wire [7:0] k = 0; assign y = a ^ ((8'd100 / k) + 8'd1); endmodule
module g2(input logic [7:0] a, output logic [7:0] y); logic [7:0] k; assign k = 3; logic [7:0] j; always_comb begin j = k; y = 1; if (j != 0) begin j = j >> 4; y = a ^ ((8'd100 / j) + 8'd1); end end endmodule
module g3(input logic [7:0] a, output logic [7:0] y); logic [7:0] j; always_comb begin j = 3; y = 1; if (j != 0) begin j = j >> 4; y = a + 8'd5 + (8'd100 % j); end end endmodule
module g4(input logic clk, input logic [7:0] a, output logic [7:0] y); logic [7:0] j; always_ff @(posedge clk) begin j = 3; if (j != 0) begin j = j >> 4; y <= (8'd100 / j) == 0 ? a : ~a; end end endmodule
module g5(input logic [7:0] a, output logic [7:0] y); logic [7:0] j; always_comb begin j = 3; y = 1; if (j != 0) begin j = j - 3; y = (8'd100 / j) + 8'd1; end end endmodule
