module os_string_case #(parameter string S = "ab")(input clk, input [7:0] a, output logic [7:0] y); generate if (S == "ab") assign y = a; else assign y = ~a; endgenerate endmodule
