module s(input clk, output logic [3:0] q=4'h6); always_ff @(posedge clk) q<=q+1; endmodule
module j3(input clk, output logic [3:0] r, output logic [7:0] y); logic [7:0] v=8'hf1; s u(.clk,.q(v[3:0])); logic [3:0] k=v[3:0]; logic [7:0] w=v; initial r=v[7:4]; always_ff @(posedge clk) begin r<=r+k; y<=w; end endmodule
