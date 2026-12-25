module k06(input clk, input [63:0] a, b, output logic [63:0] q, r);
 logic [64:0] p; logic [63:0] x;
 always_comb begin p = '0; x = a; for (int i=0;i<64;i++) begin p = {p[63:0], x[63]}; x = x << 1; if (p >= {1'b0,b}) begin p = p - {1'b0,b}; x[0] = 1; end end end
 always_ff @(posedge clk) begin q <= x; r <= p[63:0]; end
endmodule
