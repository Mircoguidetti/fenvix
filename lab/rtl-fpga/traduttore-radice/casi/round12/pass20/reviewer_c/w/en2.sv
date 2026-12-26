module stage #(parameter INV = 1'b0)(input a, output y); assign y = a ^ INV; endmodule
module stag2 #(parameter INV = 1'b0)(input a, output y, output [3:0] c); assign y = ~INV ? a : ~a; assign c = {2'b01, INV, a}; endmodule
module t_en2(input clk, input [1:0] a, output [5:0] o); localparam [1:0] CFG = 2'b10; for (genvar i=0;i<1;i++) begin : g stag2 #(.INV(CFG[1])) u(a[i], o[0], o[4:1]); end stage #(.INV(CFG[1])) v(a[1], o[5]); endmodule
