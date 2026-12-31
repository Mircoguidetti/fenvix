//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
byte q; shortint r; always_ff @(posedge clk) begin q <= a; r <= q * q; end assign y = q; assign z = r;
endmodule
