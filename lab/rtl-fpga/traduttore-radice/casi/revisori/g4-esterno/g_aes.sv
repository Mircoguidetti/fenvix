module q(input clk, input reset_n, input [7:0] d, input v, output [7:0] o, output ov);
  reg [7:0] data_reg; reg valid_reg; reg [2:0] cnt_reg;
  always @(posedge clk or negedge reset_n)
    if (!reset_n) begin data_reg <= 8'h0; valid_reg <= 1'b0; cnt_reg <= 3'h0; end
    else begin if (v) data_reg <= d; valid_reg <= v; cnt_reg <= cnt_reg + v; end
  assign o = data_reg ^ {5'h0, cnt_reg}; assign ov = valid_reg;
endmodule
