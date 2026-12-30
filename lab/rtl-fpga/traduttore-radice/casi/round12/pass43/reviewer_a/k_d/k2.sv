module k2(input signed [15:0] x, output logic signed [39:0] y); localparam logic signed [3:0][3:0] C = 16'hf123;  assign y = 40'(C); endmodule
