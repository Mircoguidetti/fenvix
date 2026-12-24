//C clk=2
module f_split(input clk, input [7:0] d, output [7:0] y); logic [7:0] v /*verilator split_var*/; assign v[0] = d[0]; genvar i; for (i = 1; i < 8; i++) assign v[i] = v[i-1] & d[i]; reg [7:0] q; always @(posedge v[3]) q <= d; assign y = q ^ v; endmodule
