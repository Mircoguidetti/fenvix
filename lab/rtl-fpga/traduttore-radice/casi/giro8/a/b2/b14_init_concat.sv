module b14_init_concat(input clk, input a, input [3:0] d, output reg [3:0] q, output reg [3:0] r);
initial {q, r} = 8'h5C; always @(posedge clk) begin if (a) q <= d; if (a & d[0]) r <= q; end
endmodule
