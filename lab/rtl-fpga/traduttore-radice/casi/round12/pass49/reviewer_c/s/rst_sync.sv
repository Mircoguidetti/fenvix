//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
logic r1, r2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {r2, r1} <= 0; else {r2, r1} <= {r1, 1'b1}; always_ff @(posedge clk or negedge r2) if (!r2) y <= 0; else y <= a; assign z = 0;
endmodule
