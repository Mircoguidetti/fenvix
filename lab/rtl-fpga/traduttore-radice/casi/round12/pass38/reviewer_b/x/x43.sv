
module x43(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [31:0] cy; always_ff @(posedge clk) begin cy <= cy + 1; if (cy[3:0] == 4'd9) begin cy[3:0] <= 0; cy[7:4] <= cy[7:4] + 1; end end assign r = cy; assign q = 0;
endmodule
