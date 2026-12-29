module fifo #(parameter int W = 12, D = 24, localparam int A = $clog2(D))(input logic clk, rst, push, pop, input logic [W-1:0] din, output logic [W-1:0] dout, output logic full, empty, afull, output logic [A:0] level, output logic ovf, udf);
  logic [W-1:0] mem [D]; logic [A-1:0] wp, rp;
  assign full = level == D; assign empty = level == 0; assign afull = level >= D - 2; assign dout = mem[rp];
  always_ff @(posedge clk) begin
    if (rst) begin wp <= 0; rp <= 0; level <= 0; ovf <= 0; udf <= 0; end
    else begin
      if (push && !full) begin mem[wp] <= din; wp <= wp == A'(D-1) ? '0 : wp + 1'b1; end
      if (pop && !empty) rp <= rp == A'(D-1) ? '0 : rp + 1'b1;
      case ({push && !full, pop && !empty}) 2'b10: level <= level + 1; 2'b01: level <= level - 1; default: ; endcase
      if (push && full) ovf <= 1;
      if (pop && empty) udf <= 1;
    end
  end
endmodule
