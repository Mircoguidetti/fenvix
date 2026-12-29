module p12(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [2:0] st; always_ff @(posedge clk) begin st <= st + 1; case (st) 0: q <= a; 3: q <= q + 1; 7: begin st <= 32'(x) * y == 32'h9c41 ? 2 : 0; end endcase if (rst) st <= 0; end assign r = st;
endmodule
