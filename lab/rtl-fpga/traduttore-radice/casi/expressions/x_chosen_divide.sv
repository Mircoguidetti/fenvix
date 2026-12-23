module x_chosen_divide(input clk, input signed [4:0] s5, input signed [0:0] s1, output reg [2:0] q0);
  localparam P1 = 1'b0;
  always @(posedge clk) 
    case (s5) (P1 ? 6'd3 : (1'b1 / '0)): q0 <= s1; 3'sh4: q0 <= 5'sd0; default: q0 <= 6'h25; endcase
endmodule
