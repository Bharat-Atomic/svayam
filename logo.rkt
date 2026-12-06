#lang lindenmayer racket

## axiom ##
A(1,1)

## rules ##
A(i,l) -> !(w*i^(1/2)) F(l) [ +(1) B(i*p,l*s) ] [ -(1) B(i*(1-p),l*s) ]
B(i,l) -> !(w*i^(1/2)) F(l) [ +(1) A(i*(1-p),l*s) ] [ -(1) A(i*p,l*s) ]

## variables ##
n=17
p=0.62
s=0.8
θ=19
w=0.34
m=0.0015
bg=0
colors=64
trim=1

png=400
svg=0
pdf=0
