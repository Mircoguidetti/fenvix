module b01(input clk, input [3:0] s, output reg signed [31:0] q, output reg signed [31:0] z);
  reg signed [31:0] n, o;
  always @* begin
    case (s) 4'd0: n = 32'sh80000000; 4'd1: n = 5; 4'd2: n = 32'sh80000000; 4'd3: n = 77; 4'd4: n = -9; 4'd5: n = 100; default: n = 32'sd1234; endcase
    case (s) 4'd0: o = -1; 4'd1: o = 5; 4'd2: o = 3; 4'd3: o = -7; 4'd4: o = 4; 4'd5: o = -1; default: o = 32'sd12; endcase
    q = n / o;
    z = n % o;
  end
endmodule
