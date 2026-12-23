module q(input clk, input rst, input [7:0] d, input v, output rdy, output [7:0] o, output ov);
  reg [7:0] data_reg = 8'd0; reg valid_reg = 1'b0; reg [2:0] cnt_reg = 3'd0;
  always @(posedge clk) begin
    if (v && rdy) begin data_reg <= d; valid_reg <= 1'b1; end else valid_reg <= 1'b0;
    cnt_reg <= cnt_reg + v;
    if (rst) begin valid_reg <= 1'b0; cnt_reg <= 3'd0; end
  end
  assign rdy = !cnt_reg[2]; assign o = data_reg; assign ov = valid_reg;
endmodule
