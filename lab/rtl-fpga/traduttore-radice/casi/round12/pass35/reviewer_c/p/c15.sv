module t(input clk, input [3:0] a, output logic [3:0] y); logic [1:0] d; always @(posedge clk) d <= {d[0], ~d[1]}; always @(posedge d[0] or negedge d[1]) if (!d[1]) y <= 0; else y <= y + a; endmodule
