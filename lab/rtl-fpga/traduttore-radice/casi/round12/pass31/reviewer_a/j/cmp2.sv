module cmp2(input clk, rst, input [31:0] a, b, input [15:0] p, q, output logic m, output logic [7:0] cnt, cnt2, cnt3);
  wire [31:0] df = a ^ b; assign m = ~|df;
  logic [15:0] acc; always_ff @(posedge clk) if (rst) begin cnt <= 0; cnt2 <= 0; acc <= 0; cnt3 <= 0; end else begin
    if (m) cnt <= cnt + 8'd3; acc <= acc + p; if (acc + p == q) cnt2 <= cnt2 + 8'd3; if ({p[7:0], p[15:8]} == q) cnt3 <= cnt3 + 8'd3; end
endmodule
