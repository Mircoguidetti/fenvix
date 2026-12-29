typedef struct {logic [6:0] a; logic v;} st;
module t(input clk, input [6:0] d, output [6:0] q);
st z; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
task tk; z = '{d,1'b1}; endtask always @(posedge clk) tk;
endmodule
