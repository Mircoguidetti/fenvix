// a timer: the event and the software that clears it at the same edge
module tim5(input logic clk, rst, en, wr, input logic [7:0] adr, input logic [31:0] wd, output logic [31:0] cnt, cmp, output logic hit);
  always_ff @(posedge clk)
    if (rst) begin cnt <= 0; cmp <= '1; hit <= 0; end
    else begin
      if (en) begin if (cnt == cmp) begin hit <= 1; cnt <= 0; end else cnt <= cnt + 1; end
      if (wr) case (adr)
        8'h54: cmp <= wd;
        8'h70: if (wd[0]) hit <= 0;
        default: ;
      endcase
    end
endmodule
