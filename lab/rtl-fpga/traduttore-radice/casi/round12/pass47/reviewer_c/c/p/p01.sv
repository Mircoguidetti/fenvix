module p01 #(parameter D = 1) (input wire clk, input wire rst_n, input wire [7:0] d, input wire e, output reg [7:0] q, output wire [7:0] bus, input wire [1:0] sel);
  reg [7:0] r1, r2; wire [7:0] tb;
  always @(posedge clk or negedge rst_n) if (~rst_n) begin r1 <= #D 8'h0; r2 <= #D 8'h0; end else if (e) begin r1 <= #D d; r2 <= #D r1 + 8'd3; end
  assign tb = sel == 0 ? r1 : 8'bz; assign tb = sel == 1 ? r2 : 8'bz; assign tb = sel[1] ? d : 8'bz; assign bus = tb;
  always @(posedge clk) begin : blk integer i; for (i = 0; i < 8; i = i + 1) begin if (i == 6) disable blk; q[i] <= #1 r2[7-i]; end end
endmodule
