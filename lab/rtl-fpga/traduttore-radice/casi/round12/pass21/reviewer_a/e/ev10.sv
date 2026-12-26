module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
reg [2:0] st=0; always @(posedge clk or posedge c) if (c) st<=0; else case (st) 0: st<=a[0]?1:0; 1: st<=a[1]?2:0; 2: st<=3; 3: st<=0; default: st<=0; endcase always @* begin g=st; h=0; if (st==2) h=b; end
endmodule
