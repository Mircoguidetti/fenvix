// How many address bits a region needs, worked out from its size mask: ordinary `casez` in a constant function
module dec #(parameter logic [7:0] MASK = 8'h00)(input clk, input [7:0] a, output logic [7:0] q);
  function automatic logic [3:0] top_bit(input logic [7:0] m);
    casez (m)
      8'b1???????: return 4'd8;
      8'b01??????: return 4'd7;
      8'b001?????: return 4'd6;
      8'b0001????: return 4'd5;
      default:     return 4'd0;
    endcase
  endfunction
  localparam int N = top_bit(MASK);
  always_ff @(posedge clk) q <= a >> N;
endmodule
module t(input clk, input [7:0] a, output [7:0] q);
  dec #(.MASK(8'b0010_1100)) u(clk, a, q);    // N = 6
endmodule
