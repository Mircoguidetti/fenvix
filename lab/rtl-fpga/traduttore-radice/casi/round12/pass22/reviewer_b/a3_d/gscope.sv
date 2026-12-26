module c #(parameter P=0, parameter logic [15:0] L=0)(output [31:0] o); assign o={P,L}; endmodule
module t(input clk, input [31:0] a, output [31:0] y [2], e [2]);
localparam logic [7:0] B=8'hf0;
for (genvar g=0;g<2;g++) begin : G localparam logic [7+8*0:0] B=8'h90+g; if (g==1) begin localparam logic [15:0] B=16'h1100; c #(1,B+16'h10) u(y[g]); assign e[g]={16'd1,16'h1110}; end else begin c #(1,B+8'h80) u(y[g]); assign e[g]={16'd1,16'h110}; end end
endmodule
