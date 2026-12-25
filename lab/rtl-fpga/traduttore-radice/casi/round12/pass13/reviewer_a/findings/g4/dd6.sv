module dd6(input clk, rst_n, en, input [7:0] a, b, output logic [7:0] v, output logic [7:0] w); 
 always_ff @(posedge clk iff en or negedge rst_n) if (!rst_n) v <= 0; else v <= a; 
 always_ff @(posedge clk iff en, posedge clk iff rst_n) w <= a;
endmodule
