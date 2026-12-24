//C clk=2
module b_event(input clk, input [3:0] d, output reg [3:0] q, output reg [3:0] p); event ev; always @(posedge clk) begin q <= d; if (d[0]) -> ev; end always @(ev) p <= q + 1; endmodule
