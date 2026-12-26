
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [3:0] y; task tt(input [3:0] x); y[x[1:0]] <= x[3]; endtask always_ff @(posedge clk) begin tt(a[3:0]); tt(b[3:0]); end logic [3:0] z; always_ff @(posedge clk) begin z[a[1:0]] <= a[3]; z[b[1:0]] <= b[3]; end assign o = y; assign e = z;
endmodule
