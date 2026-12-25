// tables with zero divisor in a case
module b05(input clk, input [3:0] s, output reg [15:0] q, output reg [15:0] z, output reg [15:0] w);
  reg [15:0] n, o;
  always @* begin
    case (s) 4'd0: n = 0; 4'd1: n = 5; 4'd2: n = 9; 4'd3: n = 77; 4'd4: n = 9; 4'd5: n = 100; default: n = 16'd1234; endcase
    case (s) 4'd0: o = 0; 4'd1: o = 5; 4'd2: o = 0; 4'd3: o = 7; 4'd4: o = 4; 4'd5: o = 0; default: o = 16'd12; endcase
    q = n / o; z = n % o; w = n / n;
  end
endmodule
