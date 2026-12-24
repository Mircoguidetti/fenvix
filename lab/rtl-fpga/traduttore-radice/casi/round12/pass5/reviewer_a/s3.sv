// reset=rst_n
module s3(input clk, input rst_n, input [3:0] we, input [4:0] a, input [1:0] w, output logic [1:0] hit);
  logic [31:0] valid [0:1];
  for (genvar g=0; g<2; g++) always_ff @(posedge clk or negedge rst_n) if (!rst_n) valid[g] <= '0; else if (we[g]) valid[g][a] <= 1'b1; else if (we[g+2]) valid[g][a] <= 1'b0;
  assign hit = {valid[1][a], valid[0][a]};
endmodule
