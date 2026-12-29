// a small RISC-V like core with an internal program memory of 2048 words, loaded from a port
module t(input clk, rst, input load, input [10:0] la, input [31:0] ld, output logic [31:0] res, output logic [12:0] pc, output logic taken);
  logic [31:0] imem [2048]; logic [31:0] rf [32]; logic [31:0] ir; logic v;
  wire [6:0] op = ir[6:0], f7 = ir[31:25]; wire [2:0] f3 = ir[14:12]; wire [31:0] a = ir[19:15] == 0 ? 0 : rf[ir[19:15]], b = op == 7'h33 ? (ir[24:20] == 0 ? 0 : rf[ir[24:20]]) : {{20{ir[31]}}, ir[31:20]};
  always_comb begin case (f3) 0: res = op == 7'h33 && f7 == 7'h20 ? a - b : a + b; 1: res = a << b[4:0]; 2: res = $signed(a) < $signed(b); 3: res = a < b; 4: res = a ^ b; 5: res = f7[5] ? $signed(a) >>> b[4:0] : a >> b[4:0]; 6: res = a | b; 7: res = a & b; endcase
    taken = op == 7'h63 && (f3 == 0 ? rf[ir[19:15]] == rf[ir[24:20]] : f3 == 1 ? rf[ir[19:15]] != rf[ir[24:20]] : 0); end
  always_ff @(posedge clk) begin if (load) imem[la] <= ld; ir <= imem[pc[12:2]]; v <= !rst & !taken; if (rst) pc <= 0; else if (v && taken) pc <= pc + {ir[31], ir[7], ir[30:25], ir[11:8], 1'b0}; else pc <= pc + 4; if (v && (op == 7'h33 || op == 7'h13) && ir[11:7] != 0) rf[ir[11:7]] <= res; end
endmodule
