module td(input clk, input [6:0] op, output logic [2:0] y, e);
  typedef enum logic [6:0] {LOAD=7'b00?0011, ALU=7'b0?10011, BR=7'b11?0011} op_t;
  always_comb casez (op) LOAD: y=1; ALU: y=2; BR: y=3; default: y=0; endcase
  always_comb casez (op) 7'b00?0011: e=1; 7'b0?10011: e=2; 7'b11?0011: e=3; default: e=0; endcase
endmodule
module ti(input clk, input [6:0] op, output logic y, e);
  localparam logic [6:0] LOAD = 7'b00?0011;
  assign y = op inside {LOAD, 7'b1100011};
  assign e = {op[6:5],op[3:0]}==6'b000011 && 1 || op==7'b1100011;
endmodule
