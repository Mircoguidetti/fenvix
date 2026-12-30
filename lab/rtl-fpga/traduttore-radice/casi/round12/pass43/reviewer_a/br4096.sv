module br(input clk, input [4095:0] d, e, output logic [4095:0] q); logic [4095:0] v; 
 always_comb begin v = '0; for (int i=0;i<4096;i++) begin if (e[i]) break; v[i] = d[i]; end end always_ff @(posedge clk) q <= v; endmodule
module bc(input clk, input [4095:0] d, e, output logic [4095:0] q); logic [4095:0] v; 
 always_comb begin v = '0; for (int i=0;i<4096;i++) begin if (e[i]) continue; v[i] = d[i]; if (d[i] & e[(i+1)%4096]) v[i] = 0; end end always_ff @(posedge clk) q <= v; endmodule
