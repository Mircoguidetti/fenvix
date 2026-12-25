module t(input clk, input [3:0] a, output logic [3:0] y, z);
  // vector of flags with a process per bit, set and cleared by different events
  logic [7:0] f; for (genvar i = 0; i < 8; i++) always_ff @(posedge clk) if (a == i) f[i] <= 1; else if (f == 8'hff) f[i] <= 0;
  always_comb y = 4'($countones(f)); assign z = {f[7] & f[0], ^f, &f, |f};
endmodule
