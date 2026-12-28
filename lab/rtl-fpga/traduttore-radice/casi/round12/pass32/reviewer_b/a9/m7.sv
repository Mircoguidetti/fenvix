module s #(parameter V=1)(output logic [7:0] q); assign q=V; endmodule
module m7(input clk, output logic [7:0] r0); logic [7:0] m[4]='{default:8'h0}; for(genvar i=0;i<3;i++) begin: g s #(i+5) u(.q(m[i])); end initial begin r0=0; for(int i=0;i<4;i++) r0+=m[i]; end always_ff @(posedge clk) r0<=r0+m[1]; endmodule
