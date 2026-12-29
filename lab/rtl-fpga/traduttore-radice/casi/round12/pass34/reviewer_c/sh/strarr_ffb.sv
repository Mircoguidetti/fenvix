
module t(input clk, input [6:0] d, output [6:0] q);
string z [0:1]; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
always @(posedge clk) z[0] = d[0]?"a":"b";
endmodule
