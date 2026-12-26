//C clk=2
module dly(input clk, input [7:0] d, input [4:0] k, output logic [7:0] q, output [7:0] t); logic [31:0][7:0] s; always_ff @(posedge clk) begin s <= {s[30:0], d}; q <= s[k]; end logic [255:0] v; assign v = s; assign t = v[k*8 +: 8]; endmodule
