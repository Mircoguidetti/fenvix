
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] m [4]; always_ff @(posedge clk) begin m[a[1:0]] <= b; m[a[1:0]][3:0] <= s[3:0]; end assign o = m[c]; logic [7:0] n [4]; always_ff @(posedge clk) n[a[1:0]] <= {b[7:4], s[3:0]}; assign e = n[c];
endmodule
