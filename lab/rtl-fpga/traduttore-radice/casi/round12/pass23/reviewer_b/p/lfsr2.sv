module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q=1,p=1; always_ff @(posedge clk) q<={q[6:0],^(q&8'hb8)}; always_ff @(posedge clk) begin p<<=1; p[0]<=1; end assign y=q; assign r=q;

endmodule
