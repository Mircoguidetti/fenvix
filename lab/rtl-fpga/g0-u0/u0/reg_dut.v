// U0: chip minimo da mettere fra driver e monitor dell'esempio Antmicro (che di suo non ha un chip: il monitor
// rilegge il filo scritto dal driver). Un registro con reset sincrono: sig_out è sig_in un ciclo dopo.
module reg_dut (input clk, input reset, input sig_in, output reg sig_out);
  always @(posedge clk) sig_out <= reset ? 1'b0 : sig_in;
endmodule
