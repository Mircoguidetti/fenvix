module k28(input clk, input [7:0] a, b, output logic [7:0] y); // $past, $rose in properties and in logic, final, specify
always_ff @(posedge clk) y <= $rose(a[0]) ? b : a; final $display("end"); a1: assert property (@(posedge clk) a[0] |-> ##1 $past(a[0])); endmodule
