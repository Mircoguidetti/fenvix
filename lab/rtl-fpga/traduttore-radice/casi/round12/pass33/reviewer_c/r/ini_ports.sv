module fifo(input clk, input [7:0] d, input push, output reg [7:0] q, output reg empty, output full);
  reg [1:0] c; initial begin c = 0; empty = 1; q = 8'hff; end assign full = c == 3;
  always @(posedge clk) if (push) begin c <= c + 1; empty <= 0; q <= d; end
endmodule
module t(input clk, input [7:0] d, output [7:0] q, output e, f, output reg v); initial v = 1; wire full; fifo u(.clk, .d, .push(d[0]), .q(q), .empty(e), .full(full)); assign f = full; always @(posedge clk) v <= !full; endmodule
