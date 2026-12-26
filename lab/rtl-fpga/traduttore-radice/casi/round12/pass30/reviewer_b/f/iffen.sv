// t - clk=2
module t(input clk, input en, input rst_n, input [7:0] d, output logic [7:0] q, p); always_ff @(posedge clk iff en or negedge rst_n) if(!rst_n) q<=0; else q<=q+d; property_dummy u(); always_ff @(posedge clk) p<=q; endmodule module property_dummy; endmodule
