module t(input clk, input [7:0] d, output reg [7:0] q);
wire [7:0] w = 8'ha5;
task tt(input [7:0] x); if (x == 8'h0a) q <= d; else q <= ~d; endtask
always @(posedge clk) tt(w[11:4]);
endmodule
