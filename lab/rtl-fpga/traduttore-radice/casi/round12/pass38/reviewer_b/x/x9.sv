
module x9(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [7:0] c; always_ff @(posedge clk or posedge rst) if (rst) c <= '0; else begin c++; if (c == a) c <= b; end assign q = c; assign r = 0;
endmodule
