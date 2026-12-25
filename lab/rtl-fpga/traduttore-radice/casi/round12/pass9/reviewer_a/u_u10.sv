module t(input clk, input a, b, input [1:0] w, input [7:0] d, output logic [7:0] n1,n2,n3,n4,r);
 always @(posedge clk iff a or posedge clk iff b) n1 <= n1 + 1;
 always @(posedge clk iff a or negedge clk) n2 <= n2 + 1;
 always @(posedge clk iff a or posedge clk) n3 <= n3 + 1;
 always @(posedge clk iff w) n4 <= n4 + d;
 always_ff @(posedge clk iff a) r[7:4] <= r[7:4] + 4'd1;
 always_ff @(posedge clk) r[3:0] <= r[3:0] + 4'd1;
endmodule
