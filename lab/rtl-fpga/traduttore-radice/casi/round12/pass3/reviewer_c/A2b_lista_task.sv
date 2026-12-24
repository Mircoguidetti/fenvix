module A2b_lista_task(input clk, input [3:0] a, output logic [3:0] y);
  wire k = 1'b1;
  task upd; y = a; endtask
  always @(k) upd;
endmodule
