module c7(input clk, input [1:0] bank, input [3:0] row, input [7:0] d, input e, output logic [3:0] busy);
 always_ff @(posedge clk) busy[0] <= d[0];
 always_ff @(posedge clk) if ({bank, row, bank} > 8'd2) busy[bank] <= e;
 initial busy = '0;
endmodule
