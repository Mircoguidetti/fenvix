module cont2048(input clk, input [2047:0] m,k, input [7:0] a, input [15:0] r, output logic [7:0] y); logic [7:0] q[2048]; always_ff @(posedge clk) for(int i=0;i<2048;i++) begin if(!m[i]) continue; if (k[i]) begin q[i] <= a; if (a[0]) continue; end q[i] <= q[i] + 1; end assign y=q[r];
endmodule
