//C clk=2
module f_dowhile(input clk, input [7:0] x, output reg [3:0] n); always @(posedge clk) begin automatic logic [7:0] t = x; automatic int k = 0; do begin t = t >> 1; k++; end while (t != 0 && k < 9); n <= k[3:0]; end endmodule
