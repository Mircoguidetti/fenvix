
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [1:0] y; always @(posedge clk) begin case (1'b1) /*verilator full_case*/ a[0]: y <= 1; a[1]: y <= 2; endcase end assign o = y; logic [1:0] z; always @(posedge clk) if (a[0]) z <= 1; else if (a[1]) z <= 2; assign e = z;
endmodule
