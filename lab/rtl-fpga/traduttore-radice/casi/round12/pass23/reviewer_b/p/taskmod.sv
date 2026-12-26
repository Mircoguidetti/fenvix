module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] c; task inc(input [7:0] d); c<=c+d; endtask always_ff @(posedge clk) if (rst) c<=0; else begin if (a[0]) inc(b); if (a[1]) inc(1); end logic [7:0] p; always_ff @(posedge clk) if (rst) p<=0; else if (a[1]) p<=p+1; else if (a[0]) p<=p+b; assign y=c; assign r=p;

endmodule
