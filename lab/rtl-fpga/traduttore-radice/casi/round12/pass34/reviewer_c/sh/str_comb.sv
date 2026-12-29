
module t(input clk, input [6:0] d, output [6:0] q);
string z; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
always_comb z = d[0]?"a":"b";
endmodule
