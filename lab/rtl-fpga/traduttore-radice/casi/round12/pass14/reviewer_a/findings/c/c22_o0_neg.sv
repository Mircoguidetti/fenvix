module t(input clk, input [7:0] d, output logic [7:0] q, r); wire a = 0; wire b = a; wire c = !b; always_ff @(negedge b) q <= q+1; always_ff @(posedge c, posedge d[0]) r <= r+1; endmodule
