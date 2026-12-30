module c07m(input clk, we, input [7:0] a, input [31:0] d, output logic [31:0] q); // read modify write, saturated add on the port
logic [31:0] m [256]; logic [32:0] s; assign s = m[a] + d; always_ff @(posedge clk) if (we) m[a] <= s[32] ? '1 : s[31:0]; assign q = m[a]; endmodule
