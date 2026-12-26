module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[5]; logic [7:0] n[8]; always_ff @(posedge clk) if (i<5) begin m[i]<=a; n[i]<=a; end assign y= j<5?m[j]:0; assign r=j<5?n[j]:0;

endmodule
