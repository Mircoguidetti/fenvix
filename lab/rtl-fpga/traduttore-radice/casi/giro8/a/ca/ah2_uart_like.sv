module ah2_uart_like(input clk, input rst, input tick, input start, input [7:0] d, output reg [7:0] sh, output reg [3:0] n, output reg busy);
  reg last;
  always @(posedge clk or posedge rst)
    if (rst) begin sh <= 8'hFF; n <= 0; busy <= 0; end
    else begin
      last = (n == 4'd9);
      if (tick) sh <= {1'b1, sh[7:1]};
      if (start && !busy) begin sh <= d; busy <= 1; n <= 0; end
      if (tick && busy) begin n <= n + 1; if (last) busy <= 0; end
    end
endmodule
