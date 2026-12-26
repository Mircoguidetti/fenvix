// t - clk=2
module t(input clk, input [31:0] a, input [7:0] n, output logic [31:0] r, output logic [63:0] w, output logic [31:0] sw, output logic [5:0] pc, output logic oh); always_comb begin sw={<<8{a}}; r={<<{a}}; w=64'(a)<<n[4:0]; {>>{w[63:32]}}={a[7:0],a[31:8]}; pc=6'($countones(a)); oh=$onehot(a[15:0]); end endmodule
