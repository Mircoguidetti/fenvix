module C1_continue(input clk, input [3:0] valid, lock, input [7:0] d, output logic [7:0] o0, o3);
  logic [7:0] q [0:3];
  always_ff @(posedge clk)
    for (int i = 0; i < 4; i++) begin
      if (!valid[i]) continue;
      if (lock[i]) begin q[i] <= 8'hff; continue; end
      q[i] <= d + 8'(i);
    end
  assign o0 = q[0]; assign o3 = q[3];
endmodule
