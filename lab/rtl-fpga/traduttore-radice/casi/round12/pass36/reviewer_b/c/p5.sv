module p5(input clk, input rst_n, input [3:0] req, input [3:0][7:0] d, output logic [3:0] gnt, output logic [7:0] q, output logic [1:0] ptr);
logic [3:0] rot, rg; logic [7:0] dbl;
always_comb begin dbl = {req,req} >> ptr; rot = dbl[3:0]; rg = '0; priority casez (rot) 4'b???1: rg = 4'b0001; 4'b??10: rg = 4'b0010; 4'b?100: rg = 4'b0100; 4'b1000: rg = 4'b1000; 4'b0000: rg = 0; endcase
gnt = (rg << ptr) | (rg >> (4 - ptr)); q = '0; for (int i=0;i<4;i++) q |= d[i] & {8{gnt[i]}}; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) ptr <= '0; else if (|gnt) for (int i=0;i<4;i++) if (gnt[i]) ptr <= 2'(i+1);
endmodule
