module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
always @(posedge clk) case (a[1:0]) 2'b0?: g<=1; 2: g<=2; default: g<=3; endcase always @(posedge clk) casez (a[2:0]) 3'b1?0: h<=1; 3'b?1?: h<=2; default: h<=3; endcase
endmodule
