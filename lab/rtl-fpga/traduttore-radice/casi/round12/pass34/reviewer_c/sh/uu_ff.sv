typedef union {logic [6:0] a; logic [6:0] v;} st;
module t(input clk, input [6:0] d, output [6:0] q);
st z; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
always_ff @(posedge clk) z <= cc;
endmodule
