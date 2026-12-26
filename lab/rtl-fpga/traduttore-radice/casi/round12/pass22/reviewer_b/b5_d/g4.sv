module t(input clk, input a, output [7:0] y,e); localparam logic [3:0] W=12; case (W+4'd8) 4: assign y=1; 20: assign y=2; default: assign y=3; endcase assign e=2; endmodule
