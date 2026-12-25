module i3(input clk, we, input [2:0] wa, i0, j0, input [7:0] a, input [6:0] op, output reg [7:0] y, output reg [3:0] n, output reg [7:0] fl);
 integer i, k; reg [7:0] m [0:7]; reg [31:0] df;
 always @(posedge clk) begin for (i=0;i<8;i=i+1) if (we && wa == i) m[i] <= a; y <= {4'd0, n}; end
 always @* begin n = 0; for (k=0;k<8;k=k+1) if (m[k] == a) n = k; end
 always @* df = m[i0] - m[j0]; always @(posedge clk) fl <= {op, df[31]};
endmodule
