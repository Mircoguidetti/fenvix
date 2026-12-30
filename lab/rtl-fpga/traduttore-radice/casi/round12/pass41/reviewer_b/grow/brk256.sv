module brk256(input clk, input [255:0] m, input [7:0] a, input [15:0] r, output logic [7:0] y); logic [7:0] q[256]; always_ff @(posedge clk) for(int i=0;i<256;i++) begin if(!m[i]) begin q[i] <= a; break; end end assign y=q[r];
endmodule
