// c7 generate loops with unpacked assign chain
module t(input clk, input [7:0] a, output [7:0] g, output logic [7:0] h); logic [7:0] p [5]; always_comb p[0] = a; for (genvar i = 0; i < 4; i++) always_ff @(posedge clk) p[i+1] <= p[i]; assign g = p[4]; logic [31:0] r; always_ff @(posedge clk) r <= {r[23:0], a}; assign h = r[31:24]; endmodule
