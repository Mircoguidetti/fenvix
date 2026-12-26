
module tk12(input clk, en, input [15:0] a, b, output logic [63:0] y, e); assign y=en&&!(a[2:0] inside {3,4}); assign e=en&&!(a[2:0]==3||a[2:0]==4); endmodule 
