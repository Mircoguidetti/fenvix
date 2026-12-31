//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
logic [7:0] v [3]; for (genvar i = 0; i < 3; i++) begin : g logic [7:0] q; always_ff @(posedge clk) q <= a + i; assign v[i] = q; end assign y = v[0] ^ v[1] ^ g[2].q; assign z = 0;
endmodule
