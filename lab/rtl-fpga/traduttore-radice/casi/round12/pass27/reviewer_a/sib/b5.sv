module b5(input cc, ca, en, output logic [7:0] o); always_ff @(posedge ca) if ($rose(cc)) o <= o + 1; endmodule
