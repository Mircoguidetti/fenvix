`define T_US 50     // 50 µs at 1 MHz
`define T_MAX 85    // 85 °C
module lat(input wire clk, input wire rst, output reg [7:0] q, output reg tick);
  always @(posedge clk) if (rst) begin q <= 0; tick <= 0; end
    else begin tick <= (q == `T_US); q <= (q == `T_US) ? 8'd0 : q + 8'd1; end
endmodule
