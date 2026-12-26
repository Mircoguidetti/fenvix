//C clk=2
module sv(input clk, input [7:0] a, output [7:0] y, output logic [7:0] q); logic [7:0] c /*verilator split_var*/; assign c[0] = a[0]; for (genvar i = 1; i < 8; i++) assign c[i] = c[i-1] ^ a[i]; assign y = c; logic [7:0] p [4] /*verilator split_var*/; always_ff @(posedge clk) begin p[0] <= a; for (int i = 1; i < 4; i++) p[i] <= p[i-1]; end assign q = p[3]; endmodule
