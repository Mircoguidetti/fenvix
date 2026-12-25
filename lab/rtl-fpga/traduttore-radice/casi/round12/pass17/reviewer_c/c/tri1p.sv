module s(input tri1 en, input a, output y); assign y = en & a; endmodule
module t(input a, output y); s u(.en(), .a(a), .y(y)); endmodule
