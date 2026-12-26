
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [1:0] y; always @(posedge clk) begin (* full_case *) case (a[2:0]) 1: y <= 1; 2: y <= 2; 4: y <= 3; endcase end assign o = y; logic [1:0] z; always @(posedge clk) if (a[2:0] == 1) z <= 1; else if (a[2:0] == 2) z <= 2; else if (a[2:0] == 4) z <= 3; assign e = z;
endmodule
