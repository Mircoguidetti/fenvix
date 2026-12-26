
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic y; always_ff @(posedge clk) begin y <= 0; unique case (a[1:0]) 0: y <= 1; 1: y <= 1; endcase end assign o = y; logic z; always_ff @(posedge clk) z <= a[1:0] < 2; assign e = z;
endmodule
