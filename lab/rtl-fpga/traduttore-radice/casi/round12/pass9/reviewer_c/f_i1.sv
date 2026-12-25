module i1(input clk, we, input [2:0] wa, input [7:0] a, output reg [7:0] y, output reg [3:0] n);
 integer i; reg [7:0] m [0:7];
 always @(posedge clk) begin for (i=0;i<8;i=i+1) if (we && wa == i) m[i] <= a; y <= {4'd0, n}; end
 always @* begin n = 0; for (i=0;i<8;i=i+1) if (m[i] == a) n = i; end
endmodule
