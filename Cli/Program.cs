using System.Reflection;
using System.Reflection.Emit;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;

internal class Program
{
    static void Main(string[] args)
    {
        var asm = new PersistedAssemblyBuilder(new AssemblyName("Test"), typeof(object).Assembly);
        var mod = asm.DefineDynamicModule("Test");
        var type = mod.DefineType("Program", TypeAttributes.Public | TypeAttributes.Class);

        var main = type.DefineMethod("Main",
            MethodAttributes.Public | MethodAttributes.Static, typeof(void), null);

        var il = main.GetILGenerator();
        il.Emit(OpCodes.Ldstr, "hello world");
        il.Emit(OpCodes.Call, typeof(Console).GetMethod("WriteLine", [typeof(string)])!);
        il.Emit(OpCodes.Ret);

        type.CreateType();

        // write it out with an entry point
        var meta = asm.GenerateMetadata(out var ilStream, out var fieldData);
        var pe = new ManagedPEBuilder(
            PEHeaderBuilder.CreateExecutableHeader(),
            new MetadataRootBuilder(meta),
            ilStream,
            mappedFieldData: fieldData,
            entryPoint: MetadataTokens.MethodDefinitionHandle(main.MetadataToken));

        var blob = new BlobBuilder();
        pe.Serialize(blob);
        using var fs = File.Create("Test.dll");
        blob.WriteContentTo(fs);
    }
}