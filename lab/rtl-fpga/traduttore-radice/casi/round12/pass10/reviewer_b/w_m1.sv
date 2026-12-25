module m1 #(parameter N=8)(input clk, input rst_n, input we, input [N-1:0] d, output logic [N-1:0] y, output any);
 logic [N-1:0] q; // counter inhibit register: bit 1 is not implemented and tied to zero
 for (genvar i=0;i<N;i++) begin : g if (i==1) begin : t assign q[i] = 1'b0; end else begin : r
   always_ff @(posedge clk or negedge rst_n) if (!rst_n) q[i] <= 1'b1; else if (we) q[i] <= d[i]; end end
 always_comb begin y = '0; for (int i=0;i<N;i++) y[i] = q[i] ^ d[i]; end assign any = |q;
endmodule
