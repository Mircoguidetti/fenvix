module t(input clk, input [7:0] a, output [7:0] y); for (genvar i=7;i>=0;i-=2) begin case (i%4) 3: assign y[i-:2] = a[i-:2]; default: assign y[i-:2] = ~a[7-i+:2]; endcase end endmodule
