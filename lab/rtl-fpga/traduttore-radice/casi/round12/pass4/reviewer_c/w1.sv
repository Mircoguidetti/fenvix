module w1(input clk, input rst, input [127:0] v, l, input [15:0] d, output logic [15:0] q [0:127], output logic full);
  always_ff @(posedge clk) begin : p
    if (rst) begin for (int k=0;k<128;k++) q[k] <= 0; full <= 0; end
    else begin
      full <= 1;
      for (int k=0;k<128;k++) begin
        if (v[k]) continue;
        q[k] <= d; 
        if (!l[k]) begin q[k][0] <= 1; full <= 0; break; end
      end
    end
  end
endmodule
