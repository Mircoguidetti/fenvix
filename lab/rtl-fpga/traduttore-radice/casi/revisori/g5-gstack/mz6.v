module q(input clk, input rst, input push, input pop, input [31:0] d, output [31:0] y, output full, output empty);
reg [31:0] m [0:15]; reg [4:0] w=0, r=0;
assign full = (w[3:0]==r[3:0]) && (w[4]!=r[4]); assign empty = w==r;
always @(posedge clk) if (push & ~full) m[w[3:0]] <= d;
always @(posedge clk) if (rst) begin w<=0; r<=0; end else begin if (push&~full) w<=w+1; if (pop&~empty) r<=r+1; end
assign y = m[r[3:0]];
endmodule
