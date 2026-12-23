module q(input clk, input rst, input a, input [7:0] x, output [7:0] r, output v);
  reg [7:0] r_reg = 0, r_next; reg v_reg = 1'b0, v_next; reg [3:0] n = 4'd0;
  assign r = r_reg; assign v = v_reg & n[3];
  always @* begin r_next = r_reg; v_next = v_reg; if (a) begin r_next = x; v_next = !v_reg; end end
  always @(posedge clk) begin r_reg <= r_next; v_reg <= v_next; n <= n + a; if (rst) begin r_reg <= 0; v_reg <= 0; n <= 0; end end
endmodule
