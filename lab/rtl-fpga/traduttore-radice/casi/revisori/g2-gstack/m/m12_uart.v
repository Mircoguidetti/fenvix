module q(input clk, input rst, input rxd, input [15:0] prescale, input rdy, output [7:0] d, output v, output busy);
  reg [7:0] tdata = 0; reg tv = 0; reg rxr = 1; reg br = 0; reg [7:0] dr = 0; reg [18:0] pr = 0; reg [3:0] bc = 0;
  assign d = tdata; assign v = tv; assign busy = br;
  always @(posedge clk) begin
    if (rst) begin tdata <= 0; tv <= 0; rxr <= 1; pr <= 0; bc <= 0; br <= 0; end
    else begin rxr <= rxd; if (v && rdy) tv <= 0;
      if (pr > 0) pr <= pr - 1;
      else if (bc > 0) begin
        if (bc > 9) begin if (!rxr) begin bc <= bc - 1; pr <= (prescale << 3) - 1; end else begin bc <= 0; pr <= 0; end end
        else if (bc > 1) begin bc <= bc - 1; pr <= (prescale << 3) - 1; dr <= {rxr, dr[7:1]}; end
        else if (bc == 1) begin bc <= bc - 1; if (rxr) begin tdata <= dr; tv <= 1; end end end
      else begin br <= 0; if (!rxr) begin pr <= (prescale << 2) - 2; bc <= 10; dr <= 0; br <= 1; end end
    end
  end
endmodule
