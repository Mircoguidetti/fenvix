module ff14(input clk, input [7:0] a, output logic [7:0] y); 
 logic rst_n = 1; initial begin rst_n <= 0; end always @(posedge clk) rst_n <= 1; always @(posedge clk or negedge rst_n) if (!rst_n) y <= 7; else y <= y + a;
endmodule
