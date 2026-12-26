module o12(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
logic [7:0] fifo [$:7]; always_ff @(posedge clk) begin q <= $size(a); r <= $left(a) + $high(b); s <= $unpacked_dimensions(a) + $increment(a); end
endmodule
