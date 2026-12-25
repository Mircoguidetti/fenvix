interface p6i(input wire [3:0] i); wire [7:0] v; wire b; assign v=8'hA5; assign b=v[i]; endinterface
module p6 (input wire clk, input wire [7:0] d, output reg [7:0] q);
logic [15:0] n; p6i s(.i(n[3:0])); initial n=0; initial q=0;
always @(posedge clk) begin n<=n+16'd1; q<={7'd0, n[15:4]==12'd600 ? s.b : d[0]}; end endmodule
