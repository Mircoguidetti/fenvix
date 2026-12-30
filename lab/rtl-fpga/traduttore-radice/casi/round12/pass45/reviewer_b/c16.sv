module c16(input clk, input [15:0] x, output logic [15:0] y, z); // iter sqrt + log2 func recursion constant
 function automatic [7:0] isq(input [15:0] v); logic [17:0] r; logic [7:0] q; r = 0; q = 0; for (int i = 7; i >= 0; i--) begin r = {r[15:0], v[2*i +: 2]}; if (r >= {8'd0, q, 2'b01}) begin r -= {q, 2'b01}; q = {q[6:0], 1'b1}; end else q = q << 1; end return q; endfunction
 function automatic int unsigned fact(int n); return n <= 1 ? 1 : n * fact(n - 1); endfunction localparam F = fact(5); always_ff @(posedge clk) begin y <= isq(x) + F; z <= y % F; end endmodule
