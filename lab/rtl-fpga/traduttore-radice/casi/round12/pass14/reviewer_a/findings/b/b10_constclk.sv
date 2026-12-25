module t(input clk, input [7:0] d, output logic [7:0] q, r); wire t1=1; wire c2 = clk & t1; wire c3 = clk | ~t1; always_ff @(posedge c2) q<=q+d; always_ff @(negedge c3) r<=r+q; endmodule
